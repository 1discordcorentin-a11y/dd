-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_muzzle__vortex_orange_02.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r11 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r11) then
				r12 = 0
			end
			K[27] = r12
			if r2 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r2) then
				r4 = 0
			end
			K[19] = r4
			if (not r8) then
				r5 = 0
			end
			K[10] = r5
			r7 = (r9 + r10)
			if r11 then
				r9 = (r12 * D[8][1])
				K[29] = r9
			else
				K[29] = 0
			end
			if r11 then
				r9 = (r12 * D[9][1])
				K[8] = r9
			else
				K[8] = 0
			end
			if r2 then
				r9 = (r4 * D[8][2])
				K[23] = r9
			else
				K[23] = 0
			end
			if r2 then
				r9 = (r4 * D[9][2])
				K[7] = r9
			else
				K[7] = 0
			end
			if r8 then
				r9 = (r5 * D[8][3])
				r10 = r9
			else
				r10 = 0
			end
			K[20] = r10
			if r8 then
				r10 = (r5 * D[9][3])
				K[17] = r10
			else
				K[17] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[27] = r11
			end
			if r2 then
				r2 = (r4 * D[10][2])
				K[19] = r2
			end
			if r8 then
				r2 = (r5 * D[10][3])
				K[10] = r2
			end
			if (not r8) then
				K[20] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r5 = (r6 * 2.0)
			r4 = floor(r5)
			r5 = (r6 + r8)
			r11 = (r8 + r2)
			r12 = (r6 + r2)
			r10 = fma(r5, 0.5, (-0.5))
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r4 < 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = (r4 > 0.0)
			r4 = (r12 and 1.0 or 0.0)
			r12 = (r8 * 2.0)
			r13 = floor(r12)
			r12 = (r3 + 0)
			r14 = (r3 + (-0.28999999165534973))
			r15 = (0.0 - r9)
			r9 = (r15 + r4)
			r4 = fma(1.5778620121603755, r12, 0.30000001192092896)
			r15 = fma(1.5778620121603755, r12, 0.30000001192092896)
			r16 = fma(1.5778620121603755, r12, 0.30000001192092896)
			r12 = fma(r14, 0.34143664066211193, 0.7575799822807312)
			r17 = fma(r14, 0.34143664066211193, 0.7575799822807312)
			r18 = fma(r14, 0.34143664066211193, 0.7575799822807312)
			r14 = (r2 * 2.0)
			r19 = (r13 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = floor(r14)
			r14 = (r13 > 0.0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = (r3 >= 0)
			r21 = (r14 and 1.0 or 0.0)
			r14 = (r3 >= 0.28999999165534973)
			r22 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r20)
			r20 = (r14 + r13)
			r14 = (r1 * (-0.036525840746621956))
			r1 = fma(r21, (-0.30000001192092896), 0.30000001192092896)
			r13 = fma(r21, (-0.30000001192092896), 0.30000001192092896)
			r23 = (0.0 - r21)
			r24 = fma(r22, r23, r21)
			r23 = fma(r21, (-0.30000001192092896), 0.30000001192092896)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (r19 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (r19 > 0.0)
			r19 = (r27 and 1.0 or 0.0)
			r27 = fma(r15, r24, r1)
			r15 = (0.0 - r3)
			r1 = fma(r22, r15, r22)
			r22 = A.ScaleAttr[2]
			r15 = fma(r16, r24, r13)
			r13 = fma(r4, r24, r23)
			r4 = (0.0 - r28)
			r28 = (r4 + r19)
			r4 = (r5 * 0)
			r5 = fma(r21, 2.0, 0)
			r21 = (r20 * 0)
			r20 = (r9 * 0)
			r9 = (r11 * 0)
			r11 = (r28 * 0)
			r28 = fma(r18, r1, r15)
			r18 = A.ScaleAttr[3]
			r15 = exp2(r14)
			r14 = fma(r12, r1, r13)
			r12 = fma(r4, 2.0, 0.0052359877154231071)
			r4 = (r5 * r21)
			r13 = (r20 * r26)
			r19 = (r11 * r25)
			r23 = fma(r9, 2.0, 0)
			r9 = (r21 * r10)
			r21 = (r12 * r11)
			r11 = fma(r17, r1, r27)
			r27 = fma(r13, (-2.0), r26)
			r13 = fma(r19, (-2.0), r25)
			r25 = (r23 * r20)
			r20 = fma(r9, (-2.0), r10)
			r9 = (r2 + (-0.5))
			r2 = (r8 + (-0.5))
			r8 = (r6 + (-0.5))
			r6 = fma(r21, (-2.0), r12)
			r12 = fma(r15, (-40.000038147009036), 40.000038147009036)
			r15 = fma(r25, (-2.0), r23)
			r25 = fma(r9, 1.5707963705062866, r27)
			r27 = fma(r2, 6.2831854820251465, r13)
			r13 = fma(r4, (-2.0), r5)
			r4 = fma(r8, 1.5707963705062866, r20)
			r8 = fma(r3, 1, r11)
			r11 = fma(r3, 1, r14)
			r14 = fma(r3, 1, r28)
			r3 = fma(r15, r12, r25)
			r25 = fma(r6, r12, r27)
			r27 = fma(r13, r12, r4)
			r12 = (r8 * r22)
			r22 = (r7 * r11)
			r7 = (r14 * r18)
			r14 = cos(r3)
			K[13] = (r12 * D[3][3])
			r12 = sin(r3)
			r3 = cos(r25)
			K[12] = (r22 * D[3][2])
			r22 = sin(r25)
			K[16] = (r7 * D[3][4])
			r7 = cos(r27)
			r25 = sin(r27)
			r27 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			K[25] = (0.0 - r12)
			K[26] = (r14 * r3)
			K[22] = (r14 * r7)
			r8 = (r7 * r3)
			r4 = (r25 * r22)
			r13 = (r7 * r22)
			r7 = (r25 * r3)
			K[9] = (r14 * r25)
			K[21] = (r14 * r22)
			K[30] = fma(r12, r8, r4)
			K[28] = fma(r12, r4, r8)
			r8 = (0.0 - r13)
			K[14] = fma(r12, r7, r8)
			r8 = (0.0 - r7)
			K[11] = fma(r12, r13, r8)
			r12 = (r27 * D[6][1])
			r8 = (r27 * D[5][1])
			r13 = (r27 * D[4][1])
			r27 = fma(r18, D[6][2], r12)
			r12 = fma(r18, D[4][2], r13)
			r13 = fma(r18, D[5][2], r8)
			r18 = fma(r11, D[4][3], r12)
			r12 = fma(r11, D[5][3], r13)
			K[15] = (r18 + D[4][4])
			r18 = fma(r11, D[6][3], r27)
			K[24] = (r12 + D[5][4])
			K[18] = (r18 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-0.10000000149011612), r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r5)
			r5 = (K[12] * r8)
			r8 = (K[16] * r7)
			r7 = (r6 * K[25])
			r9 = fma(r5, K[26], r7)
			r7 = (r6 * K[22])
			r10 = (r6 * K[9])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[30], r7)
			r7 = fma(K[21], r8, r9)
			r9 = fma(0.0, r5, r11)
			r11 = fma(r5, K[14], r10)
			r5 = fma(K[11], r8, r6)
			r6 = (0.0 + r7)
			r7 = fma(K[28], r8, r11)
			r11 = (0.0 + r5)
			r5 = fma(0.0, r8, r9)
			r8 = (r6 * K[29])
			r9 = (r6 * K[27])
			r10 = fma(r11, K[23], r8)
			r8 = (r6 * K[8])
			r6 = (0.0 + r7)
			r7 = fma(r11, K[19], r9)
			r9 = fma(r11, K[7], r8)
			r8 = fma(r6, K[20], r10)
			r10 = (r5 + 1.0)
			r5 = fma(r6, K[10], r7)
			r7 = fma(r6, K[17], r9)
			r9 = fma(K[15], r10, r8)
			r8 = fma(K[18], r10, r5)
			r5 = fma(K[24], r10, r7)
			r7 = (r9 * W[11][1])
			r10 = (r9 * W[10][1])
			r6 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r5, W[11][2], r7)
			r7 = fma(r5, W[10][2], r10)
			r10 = fma(r5, W[9][2], r6)
			r6 = fma(r5, W[8][2], r11)
			r5 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[9][3], r10)
			r10 = fma(r8, W[8][3], r6)
			r6 = (r5 + W[11][4])
			r5 = (r9 + W[10][4])
			r9 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r4 = r7
			r3 = r9
			r1 = r5
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

