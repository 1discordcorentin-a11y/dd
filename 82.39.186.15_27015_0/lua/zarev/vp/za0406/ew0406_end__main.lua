-- oink.industries
-- lua source: lua/zarev/vp/za0406/ew0406_end__main.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[14] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[19] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[22] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[22] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r9 * 2.0)
			r2 = floor(r12)
			r12 = (r3 + 0)
			r5 = (r11 < 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r11 > 0.0)
			r11 = (r5 and 1.0 or 0.0)
			r5 = fma(r12, 7.4117645718234648, 0)
			r7 = fma(r12, 7.4117645718234648, 0)
			r8 = fma(r12, 7.4117645718234648, 0)
			r12 = (0.0 - r10)
			r10 = (r12 + r11)
			r11 = (r3 + (-0.17000000178813934))
			r12 = (r2 < 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.46000000834465027))
			r15 = (r2 > 0.0)
			r2 = (r15 and 1.0 or 0.0)
			r15 = (r6 * 2.0)
			r16 = fma(r11, 0.86206894602701911, 1.2599999904632568)
			r17 = floor(r15)
			r15 = fma(0.24074073563060308, r12, 1.5099999904632568)
			r18 = (0.0 - r14)
			r14 = (r18 + r2)
			r18 = (r4 + r9)
			r2 = fma(r11, 0.86206894602701911, 1.2599999904632568)
			r19 = fma(r11, 0.86206894602701911, 1.2599999904632568)
			r11 = (r4 + r6)
			r20 = (r9 + r6)
			r21 = fma(0.24074073563060308, r12, 1.5099999904632568)
			r22 = fma(r18, 0.5, (-0.5))
			r18 = fma(0.24074073563060308, r12, 1.5099999904632568)
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r20, 0.5, (-0.5))
			r20 = (r22 * 0)
			r22 = (r17 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r17 > 0.0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = (r3 >= 0)
			r24 = (r22 and 1.0 or 0.0)
			r22 = (r12 * 0)
			r12 = (r3 >= 0.17000000178813934)
			r25 = (r12 and 1.0 or 0.0)
			r12 = (r11 * 0)
			r11 = fma(r20, 2.0, 0)
			r20 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = (0.0 - r23)
			r23 = (r28 + r17)
			r17 = fma(r24, 0, 0)
			r28 = (r3 >= 0.46000000834465027)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(r24, 0, 0)
			r30 = fma(r24, 0, 0)
			r31 = (0.0 - r25)
			r32 = fma(r24, r31, r24)
			r24 = fma(r12, 2.0, 0)
			r12 = fma(r22, 2.0, 0)
			r22 = (0.0 - r29)
			r31 = fma(r25, r22, r25)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r5, r32, r17)
			r5 = fma(r7, r32, r28)
			r28 = fma(r8, r32, r30)
			r32 = (r14 * 0)
			r14 = (r23 * 0)
			r23 = (0.0 - r3)
			r30 = fma(r29, r23, r29)
			r29 = fma(r2, r31, r25)
			r2 = fma(r16, r31, r5)
			r5 = fma(r19, r31, r28)
			r31 = (r10 * 0)
			r10 = (r11 * r32)
			r19 = fma(r21, r30, r29)
			r21 = A.ScaleAttr[2]
			r29 = fma(r15, r30, r2)
			r15 = A.ScaleAttr[4]
			r2 = (r24 * r14)
			r28 = fma(r18, r30, r5)
			r18 = A.ScaleAttr[3]
			r5 = (r32 * r20)
			r32 = (r31 * r27)
			r30 = (r14 * r26)
			r14 = fma(r10, (-2.0), r11)
			r11 = fma(r2, (-2.0), r24)
			r24 = fma(r5, (-2.0), r20)
			r20 = fma(r32, (-2.0), r27)
			r32 = fma(r30, (-2.0), r26)
			r30 = (r12 * r31)
			r31 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r9 + (-0.5))
			r9 = fma(r30, (-2.0), r12)
			r30 = fma(r31, 0, r24)
			r24 = fma(r4, 0, r20)
			r4 = fma(r6, 0, r32)
			r32 = (r1 + D[2][4])
			r6 = fma(r3, 1.6399999856948853, r29)
			r29 = fma(r3, 1.6399999856948853, r19)
			r19 = fma(r14, r1, r30)
			r14 = fma(r9, r1, r24)
			r9 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r20 = fma(r11, r1, r4)
			r4 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r31 = (r6 * r21)
			r21 = fma(r3, 1.6399999856948853, r28)
			r3 = sin(r14)
			r28 = cos(r19)
			r6 = sin(r19)
			K[17] = (r31 * D[3][3])
			r31 = cos(r14)
			r14 = (r13 * r29)
			r29 = cos(r20)
			r13 = sin(r20)
			r20 = (r21 * r18)
			K[26] = (r14 * D[3][2])
			r14 = (r32 * (-0.23446521317051744))
			r18 = exp2(r14)
			r14 = fma((-6.1531303535027346), r18, 6.1531303535027346)
			r18 = (0.0 - r14)
			r14 = (r32 + r18)
			r18 = (r14 * 6.6666677263049641)
			r14 = (r18 * 0)
			r18 = (r14 * 0)
			r21 = (r14 * 0)
			r19 = (r14 * 0.0010000000474974513)
			r14 = (r32 * (-0.23446521317051744))
			r32 = exp2(r14)
			r14 = fma(r32, (-6.6666677263049641), 6.6666677263049641)
			r32 = fma(r14, r9, r18)
			K[12] = (r20 * D[3][4])
			K[13] = (0.0 - r3)
			K[28] = (r31 * r29)
			K[10] = (r31 * r28)
			r20 = (r28 * r29)
			r18 = (r6 * r13)
			r9 = (r28 * r13)
			r28 = (r6 * r29)
			K[15] = fma(r3, r20, r18)
			K[16] = (r31 * r13)
			K[21] = (r31 * r6)
			r6 = fma(r14, r24, r21)
			r21 = (0.0 - r28)
			K[24] = fma(r3, r9, r21)
			r21 = fma(r32, r15, r4)
			r32 = (0.0 - r9)
			K[29] = fma(r3, r28, r32)
			r32 = fma(r14, r30, r19)
			r14 = fma(r6, r15, r11)
			K[25] = fma(r3, r18, r20)
			r20 = (r21 * D[4][1])
			r18 = (r21 * D[6][1])
			r3 = fma(r32, r15, r1)
			r1 = (r21 * D[5][1])
			r21 = fma(r14, D[4][2], r20)
			r20 = fma(r14, D[6][2], r18)
			r18 = fma(r14, D[5][2], r1)
			r1 = fma(r3, D[4][3], r21)
			r21 = fma(r3, D[5][3], r18)
			K[23] = (r1 + D[4][4])
			r1 = fma(r3, D[6][3], r20)
			K[20] = (r21 + D[5][4])
			K[8] = (r1 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[17] * r8)
			r8 = (K[26] * r6)
			r6 = (r5 * K[13])
			r9 = (K[12] * r7)
			r7 = fma(r8, K[28], r6)
			r6 = (r5 * K[10])
			r10 = fma(r8, K[15], r6)
			r6 = fma(K[16], r9, r7)
			r7 = (r5 * K[21])
			r11 = fma(K[24], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[29], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[30])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[25], r9, r5)
			r5 = fma(r7, K[9], r11)
			r11 = (r10 * K[18])
			r8 = (0.0 + r6)
			r6 = fma(0.0, r9, r12)
			r9 = (r10 * K[14])
			r10 = fma(r7, K[19], r11)
			r11 = fma(r8, K[27], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r7, K[11], r9)
			r7 = fma(r8, K[7], r10)
			r10 = fma(K[23], r5, r11)
			r11 = fma(r8, K[22], r6)
			r8 = fma(K[20], r5, r7)
			r7 = (r10 * W[11][1])
			r6 = (r10 * W[10][1])
			r9 = (r10 * W[8][1])
			r12 = (r10 * W[9][1])
			r10 = fma(K[8], r5, r11)
			r11 = fma(r8, W[11][2], r7)
			r7 = fma(r8, W[10][2], r6)
			r6 = fma(r8, W[8][2], r9)
			r9 = fma(r8, W[9][2], r12)
			r12 = fma(r10, W[11][3], r11)
			r11 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[8][3], r6)
			r6 = fma(r10, W[9][3], r9)
			r9 = (r12 + W[11][4])
			r12 = (r11 + W[10][4])
			r11 = (r7 + W[8][4])
			r7 = (r6 + W[9][4])
			r3 = r11
			r4 = r7
			r1 = r12
			r2 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

