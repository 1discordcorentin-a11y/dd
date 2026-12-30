-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_muzzle__muzzle.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r5 = 0
			end
			K[30] = r5
			if (not r12) then
				r2 = 0
			end
			K[10] = r2
			if r9 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r13 * D[8][1])
				K[30] = r10
			end
			if r11 then
				r10 = (r13 * D[9][1])
				K[24] = r10
			else
				K[24] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[9] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[20] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[10] = r11
			end
			if (not r12) then
				K[20] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[15] = r5
			if r9 then
				r12 = (r5 * D[8][3])
				K[12] = r12
			else
				K[12] = 0
			end
			if r9 then
				r12 = (r5 * D[9][3])
				K[22] = r12
			else
				K[22] = 0
			end
			if r9 then
				r9 = (r5 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r3 + 0)
			r2 = (r11 < 0.0)
			r13 = (r2 and 1.0 or 0.0)
			r2 = (r11 > 0.0)
			r11 = (r2 and 1.0 or 0.0)
			r2 = fma(r12, 7.7142868394754318, 0.64999997615814209)
			r10 = fma(r12, 7.7142868394754318, 0.64999997615814209)
			r7 = fma(r12, 7.7142868394754318, 0.64999997615814209)
			r12 = (r9 * 2.0)
			r8 = (0.0 - r13)
			r13 = (r8 + r11)
			r11 = floor(r12)
			r12 = (r5 * 2.0)
			r8 = floor(r12)
			r12 = (r3 + (-0.15999999642372131))
			r14 = (r3 + (-0.28999999165534973))
			r15 = (r11 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.070000000298023224))
			r17 = (r11 > 0.0)
			r11 = (r17 and 1.0 or 0.0)
			r17 = (r8 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(0.61538405108026539, r12, 1.3400000333786011)
			r19 = (r8 > 0.0)
			r8 = (r19 and 1.0 or 0.0)
			r19 = fma(1.6666664735034575, r15, 1.190000057220459)
			r20 = fma(1.6666664735034575, r15, 1.190000057220459)
			r21 = fma(1.6666664735034575, r15, 1.190000057220459)
			r15 = fma(0.61538405108026539, r12, 1.3400000333786011)
			r22 = fma(0.61538405108026539, r12, 1.3400000333786011)
			r12 = fma(r14, 0.11267611545788939, 1.4199999570846558)
			r23 = fma(r14, 0.11267611545788939, 1.4199999570846558)
			r24 = fma(r14, 0.11267611545788939, 1.4199999570846558)
			r14 = (r3 >= 0)
			r25 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r16)
			r16 = (r14 + r11)
			r11 = (0.0 - r18)
			r18 = (r11 + r8)
			r11 = (r4 + r9)
			r8 = (r3 >= 0.070000000298023224)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r9 + r5)
			r26 = fma(r25, (-0.64999997615814209), 0.64999997615814209)
			r27 = fma(r25, (-0.64999997615814209), 0.64999997615814209)
			r28 = fma(r25, (-0.64999997615814209), 0.64999997615814209)
			r29 = (r4 + r5)
			r30 = (0.0 - r14)
			r31 = fma(r25, r30, r25)
			r30 = fma(r11, 0.5, (-0.5))
			r11 = fma(r8, 0.5, (-0.5))
			r8 = (r3 >= 0.15999999642372131)
			r25 = (r8 and 1.0 or 0.0)
			r8 = fma(r29, 0.5, (-0.5))
			r29 = fma(r2, r31, r26)
			r2 = (r30 * 0)
			r30 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = fma(r10, r31, r27)
			r10 = (r3 >= 0.28999999165534973)
			r27 = (r10 and 1.0 or 0.0)
			r10 = A.ScaleAttr[4]
			r34 = (0.0 - r25)
			r35 = fma(r14, r34, r14)
			r14 = (r11 * 0)
			r11 = fma(r7, r31, r28)
			r7 = (r8 * 0)
			r8 = (0.0 - r27)
			r31 = fma(r25, r8, r25)
			r25 = fma(r19, r35, r29)
			r19 = fma(r2, 2.0, 0)
			r2 = fma(r14, 2.0, 0)
			r14 = fma(r20, r35, r33)
			r33 = A.ScaleAttr[2]
			r20 = fma(r21, r35, r11)
			r11 = fma(r7, 2.0, 0)
			r7 = (r13 * 0)
			r13 = (r16 * 0)
			r16 = (r18 * 0)
			r18 = fma(r17, r31, r25)
			r17 = fma(r15, r31, r14)
			r14 = fma(r22, r31, r20)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = (r11 * r7)
			r22 = (r19 * r13)
			r31 = (r2 * r16)
			r15 = (r13 * r30)
			r13 = (r16 * r26)
			r16 = (0.0 - r3)
			r25 = fma(r27, r16, r27)
			r27 = fma(r20, (-2.0), r11)
			r11 = (r7 * r32)
			r7 = fma(r22, (-2.0), r19)
			r22 = fma(r31, (-2.0), r2)
			r2 = fma(r15, (-2.0), r30)
			r30 = (r4 + (-0.5))
			r4 = fma(r23, r25, r17)
			r23 = A.ScaleAttr[3]
			r17 = fma(r13, (-2.0), r26)
			r26 = fma(r11, (-2.0), r32)
			r32 = (r5 + (-0.5))
			r5 = (r9 + (-0.5))
			r9 = fma(r12, r25, r18)
			r12 = fma(r30, 0, r2)
			r2 = fma(r24, r25, r14)
			r24 = fma(r3, 1.5, r4)
			r4 = fma(r32, 0, r26)
			r26 = fma(r5, 0, r17)
			r17 = (r1 + D[2][4])
			r5 = fma(r7, r1, r12)
			r7 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r25 = fma(r3, 1.5, r2)
			r2 = (r24 * r33)
			r33 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r30 = fma(r27, r1, r4)
			r27 = fma(r22, r1, r26)
			r22 = fma(r3, 1.5, r9)
			K[29] = (r2 * D[3][3])
			r2 = cos(r5)
			r9 = sin(r5)
			r5 = sin(r30)
			r3 = cos(r30)
			r30 = (r6 * r22)
			r22 = cos(r27)
			r6 = sin(r27)
			r27 = (r25 * r23)
			K[25] = (r30 * D[3][2])
			r30 = ((-0.074000599547213899) * r17)
			r23 = exp2(r30)
			r30 = fma((-19.495720694526682), r23, 19.495720694526682)
			r23 = (0.0 - r30)
			r30 = (r23 + r17)
			r23 = (r30 * 19.999995231629555)
			r30 = (r23 * 0)
			r23 = (r30 * 0)
			r25 = (r30 * (-1))
			r26 = (r30 * 0)
			r30 = ((-0.074000599547213899) * r17)
			r17 = exp2(r30)
			r30 = fma(r17, (-19.999995231629555), 19.999995231629555)
			r17 = fma(r30, r7, r23)
			K[7] = (r3 * r2)
			r23 = (r2 * r22)
			r7 = (r9 * r6)
			K[26] = (r27 * D[3][4])
			K[27] = (r3 * r22)
			K[28] = (0.0 - r5)
			r27 = fma(r30, r12, r25)
			r25 = (r2 * r6)
			K[13] = fma(r5, r23, r7)
			r2 = (r9 * r22)
			K[11] = (r3 * r6)
			K[14] = (r3 * r9)
			r3 = (0.0 - r2)
			K[18] = fma(r5, r25, r3)
			r3 = fma(r17, r10, r33)
			r17 = (0.0 - r25)
			K[16] = fma(r5, r2, r17)
			K[19] = fma(r5, r7, r23)
			r7 = fma(r30, r32, r26)
			r30 = fma(r27, r10, r24)
			r24 = (r3 * D[4][1])
			r27 = (r3 * D[6][1])
			r26 = fma(r7, r10, r14)
			r14 = (r3 * D[5][1])
			r3 = fma(r30, D[4][2], r24)
			r24 = fma(r30, D[5][2], r14)
			r14 = fma(r26, D[4][3], r3)
			r3 = fma(r30, D[6][2], r27)
			r27 = fma(r26, D[5][3], r24)
			K[17] = (r14 + D[4][4])
			r14 = fma(r26, D[6][3], r3)
			K[21] = (r27 + D[5][4])
			K[23] = (r14 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[29] * r8)
			r8 = (K[25] * r6)
			r6 = (r5 * K[28])
			r9 = (r5 * K[7])
			r10 = (K[26] * r7)
			r7 = fma(r8, K[27], r6)
			r6 = fma(r8, K[13], r9)
			r9 = fma(K[11], r10, r7)
			r7 = (r5 * K[14])
			r11 = (0.0 * r5)
			r5 = fma(K[18], r10, r6)
			r6 = (0.0 + r9)
			r9 = fma(r8, K[16], r7)
			r7 = fma(0.0, r8, r11)
			r8 = (0.0 + r5)
			r5 = (r6 * K[30])
			r11 = fma(K[19], r10, r9)
			r9 = (r6 * K[24])
			r12 = fma(0.0, r10, r7)
			r7 = fma(r8, K[9], r5)
			r5 = (0.0 + r11)
			r11 = (r6 * K[8])
			r6 = fma(r8, K[20], r9)
			r9 = fma(r5, K[12], r7)
			r7 = (r12 + 1.0)
			r12 = fma(r8, K[10], r11)
			r11 = fma(r5, K[22], r6)
			r6 = fma(K[17], r7, r9)
			r9 = fma(r5, K[15], r12)
			r12 = fma(K[21], r7, r11)
			r11 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r8 = fma(K[23], r7, r9)
			r7 = (r6 * W[2][1])
			r9 = fma(r12, W[0][2], r11)
			r11 = fma(r12, W[1][2], r5)
			r5 = (r6 * W[3][1])
			r10 = (r6 * W[9][1])
			r13 = (r6 * W[8][1])
			r14 = fma(r12, W[2][2], r7)
			r7 = fma(r8, W[0][3], r9)
			r9 = fma(r8, W[1][3], r11)
			r11 = fma(r12, W[3][2], r5)
			r5 = fma(r12, W[8][2], r13)
			r13 = fma(r8, W[2][3], r14)
			r14 = (r7 + W[0][4])
			r7 = (r9 + W[1][4])
			r9 = fma(r8, W[3][3], r11)
			r11 = fma(r8, W[8][3], r5)
			r5 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r9 + W[3][4])
			r9 = (r5 + 0.10000000149011612)
			r5 = fma(r7, W[7][2], r13)
			r13 = fma(r7, W[6][2], r15)
			r15 = (r6 * W[11][1])
			r6 = fma(r9, W[7][3], r5)
			r5 = fma(r9, W[6][3], r13)
			r9 = fma(r12, W[11][2], r15)
			r15 = fma(r12, W[9][2], r10)
			r12 = fma(r14, W[7][4], r6)
			r6 = fma(r14, W[6][4], r5)
			r5 = (1.0 / r12)
			r12 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[9][3], r15)
			r8 = (r12 + W[11][4])
			r12 = (r9 + W[9][4])
			r9 = (r11 + W[8][4])
			r11 = (r6 * r5)
			r4 = r9
			r3 = r12
			r12 = (r11 * r8)
			r1 = r12
			r2 = r8
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

