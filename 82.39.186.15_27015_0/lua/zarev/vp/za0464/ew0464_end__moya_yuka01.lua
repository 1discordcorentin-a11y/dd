-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__moya_yuka01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[25] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[26] = r6
			else
				K[26] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[21] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[14] = r9
			else
				K[14] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[25] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[21] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r9 < 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.11999999731779099))
			r13 = (r9 > 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = (r2 * 2.0)
			r14 = (r3 + 0)
			r15 = floor(r13)
			r13 = fma(2.0000002793967657, r10, 1.3899999856948853)
			r16 = fma(0.37500000582076592, r10, 0.55000001192092896)
			r17 = fma(2.0000002793967657, r10, 1.3899999856948853)
			r10 = (r11 * 2.0)
			r18 = fma(r14, 3.0833334419876359, 1.0199999809265137)
			r19 = floor(r10)
			r10 = fma(r14, 1.3333335816860254, 0.38999998569488525)
			r20 = fma(r14, 3.0833334419876359, 1.0199999809265137)
			r14 = (r3 + (-0.2800000011920929))
			r21 = (0.0 - r6)
			r6 = (r21 + r9)
			r9 = (r3 + (-0.47999998927116394))
			r21 = (r3 + (-0.69999998807907104))
			r22 = fma(1.1500001639127828, r14, 1.7100000381469727)
			r23 = fma(0.39999994039535169, r14, 0.61000001430511475)
			r24 = fma(1.1500001639127828, r14, 1.7100000381469727)
			r14 = (r15 < 0.0)
			r25 = (r14 and 1.0 or 0.0)
			r14 = fma(0.63636303292817975, r9, 1.940000057220459)
			r26 = (r15 > 0.0)
			r15 = (r26 and 1.0 or 0.0)
			r26 = fma(0.27272728504228205, r9, 0.68999999761581421)
			r27 = fma(0.63636303292817975, r9, 1.940000057220459)
			r9 = fma(r21, 0.5166665507687509, 2.0799999237060547)
			r28 = fma(r21, 0.16666669978035689, 0.75)
			r29 = fma(r21, 0.5166665507687509, 2.0799999237060547)
			r21 = (r19 < 0.0)
			r30 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r25)
			r25 = (r21 + r15)
			r21 = (r19 > 0.0)
			r19 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0.11999999731779099)
			r31 = (r21 and 1.0 or 0.0)
			r21 = (r1 * (-0.043943305035189187))
			r32 = (0.0 - r30)
			r30 = (r32 + r19)
			r19 = fma(r15, (-0.38999998569488525), 0.38999998569488525)
			r32 = fma(r15, (-1.0199999809265137), 1.0199999809265137)
			r33 = fma(r15, (-1.0199999809265137), 1.0199999809265137)
			r34 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = (r7 * 0)
			r7 = (0.0 - r31)
			r35 = fma(r15, r7, r15)
			r7 = (r25 * 1)
			r25 = fma(r34, 2.0, 0)
			r34 = exp2(r21)
			r21 = fma(r12, 2.0, 0.0087266461923718452)
			r12 = fma(r5, 2.0, 0)
			r5 = fma(r18, r35, r33)
			r33 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r36 = (r3 >= 0.2800000011920929)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(r10, r35, r19)
			r19 = fma(r20, r35, r32)
			r32 = (r30 * 0)
			r30 = (0.0 - r37)
			r20 = fma(r31, r30, r31)
			r31 = (r3 >= 0.47999998927116394)
			r30 = (r31 and 1.0 or 0.0)
			r31 = (r6 * 1)
			r6 = (r25 * r7)
			r35 = (r3 >= 1)
			r10 = (r35 and 1.0 or 0.0)
			r35 = fma(r13, r20, r5)
			r5 = (0.0 - r30)
			r13 = fma(r37, r5, r37)
			r37 = fma(r16, r20, r36)
			r16 = A.ScaleAttr[2]
			r36 = fma(r17, r20, r19)
			r17 = fma(r34, (-33.33336512250753), 33.33336512250753)
			r34 = fma(r6, (-2.0), r25)
			r6 = fma(r22, r13, r35)
			r22 = fma(r23, r13, r37)
			r23 = (r21 * r32)
			r37 = fma(r24, r13, r36)
			r13 = A.ScaleAttr[4]
			r24 = (r12 * r31)
			r36 = (r3 >= 0.69999998807907104)
			r3 = (r36 and 1.0 or 0.0)
			r36 = (r7 * r33)
			r7 = (r1 + D[2][4])
			r1 = fma(r23, (-2.0), r21)
			r21 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r35 = A.LocalVecAttr[3]
			r25 = (r32 * r18)
			r32 = fma(r24, (-2.0), r12)
			r24 = (0.0 - r3)
			r12 = fma(r30, r24, r30)
			r24 = fma(r36, (-2.0), r33)
			r33 = (r31 * r15)
			r31 = (r7 * r7)
			r36 = fma(r25, (-2.0), r18)
			r25 = (0.0 - r10)
			r18 = fma(r3, r25, r3)
			r25 = fma(r14, r12, r6)
			r6 = fma(r27, r12, r37)
			r37 = fma(r26, r12, r22)
			r12 = (r31 * 0)
			r31 = fma(r33, (-2.0), r15)
			r15 = (r4 + (-0.5))
			r4 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = (r12 * 0.5)
			r33 = (r2 * (-1))
			r2 = (r12 * 0.5)
			r22 = (r2 * 0)
			r2 = (r12 * 0.5)
			r12 = (r2 * 0)
			r2 = fma(r4, 0, r31)
			r31 = fma(r11, 6.2831854820251465, r36)
			r11 = A.LocalPosAttr[1]
			r36 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r26 = fma(r15, 0.17453292012214661, r24)
			r24 = fma(r28, r18, r37)
			r28 = A.ScaleAttr[3]
			r37 = fma(r32, r17, r2)
			r32 = fma(r1, r17, r31)
			r31 = fma(r34, r17, r26)
			r26 = fma(r29, r18, r6)
			r6 = fma(r7, r21, r12)
			r21 = fma(r7, r23, r33)
			r23 = fma(r9, r18, r25)
			r18 = fma(r10, 0.80000001192092896, r24)
			r24 = cos(r37)
			r25 = sin(r37)
			r37 = fma(r10, 2.2349998950958252, r26)
			r26 = sin(r32)
			r9 = cos(r32)
			r32 = fma(r10, 2.2349998950958252, r23)
			K[17] = sin(r31)
			r10 = (r18 * r16)
			r16 = cos(r31)
			r31 = fma(r7, r35, r22)
			r7 = fma(r6, r13, r11)
			r11 = (r8 * r32)
			K[20] = (r10 * D[3][3])
			r10 = fma(r21, r13, r36)
			r36 = (r37 * r28)
			r37 = (r24 * r26)
			r28 = (r9 * r25)
			K[22] = (r11 * D[3][2])
			r11 = (r24 * r9)
			r21 = (r26 * r25)
			r8 = fma(r31, r13, r4)
			r4 = (0.0 - r28)
			K[8] = fma(K[17], r37, r4)
			K[30] = (r36 * D[3][4])
			K[28] = (r16 * r24)
			K[11] = fma(K[17], r21, r11)
			K[12] = (r16 * r25)
			K[9] = fma(K[17], r11, r21)
			K[15] = (r16 * r26)
			K[13] = (r16 * r9)
			r16 = (0.0 - r37)
			K[16] = fma(K[17], r28, r16)
			r16 = (r7 * D[6][1])
			r28 = (r7 * D[4][1])
			r37 = fma(r10, D[6][2], r16)
			r16 = (r7 * D[5][1])
			r7 = fma(r10, D[4][2], r28)
			r28 = fma(r10, D[5][2], r16)
			r16 = fma(r8, D[4][3], r7)
			r7 = fma(r8, D[5][3], r28)
			K[24] = (r16 + D[4][4])
			r16 = fma(r8, D[6][3], r37)
			K[18] = (r7 + D[5][4])
			K[19] = (r16 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r5)
			r5 = (K[22] * r8)
			r8 = (r6 * K[8])
			r9 = (K[30] * r7)
			r7 = (r6 * K[28])
			r10 = fma(r5, K[11], r8)
			r8 = (r6 * K[9])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[12], r7)
			r7 = fma(K[15], r9, r10)
			r10 = fma(r5, K[16], r8)
			r8 = fma(0.0, r5, r11)
			r11 = (0.0 - r9)
			r5 = fma(K[17], r11, r6)
			r11 = (0.0 + r7)
			r7 = fma(K[13], r9, r10)
			r10 = (0.0 + r5)
			r5 = fma(0.0, r9, r8)
			r9 = (r11 * K[29])
			r8 = (0.0 + r7)
			r7 = (r11 * K[26])
			r6 = (r11 * K[27])
			r11 = fma(r10, K[23], r9)
			r9 = (r5 + 1.0)
			r5 = fma(r10, K[7], r7)
			r7 = fma(r10, K[25], r6)
			r10 = fma(r8, K[21], r11)
			r11 = fma(r8, K[14], r5)
			r5 = fma(r8, K[10], r7)
			r8 = fma(K[24], r9, r10)
			r10 = fma(K[18], r9, r11)
			r11 = (r8 * W[0][1])
			r7 = fma(K[19], r9, r5)
			r5 = (r8 * W[1][1])
			r9 = (r8 * W[2][1])
			r6 = fma(r10, W[0][2], r11)
			r11 = fma(r10, W[1][2], r5)
			r5 = fma(r10, W[2][2], r9)
			r9 = fma(r7, W[0][3], r6)
			r6 = (r8 * W[3][1])
			r12 = fma(r7, W[1][3], r11)
			r11 = fma(r7, W[2][3], r5)
			r5 = (r9 + W[0][4])
			r9 = fma(r10, W[3][2], r6)
			r6 = (r12 + W[1][4])
			r12 = (r11 + W[2][4])
			r11 = (r5 * W[7][1])
			r13 = fma(r7, W[3][3], r9)
			r9 = (r5 * W[6][1])
			r5 = (r12 + 0.20000000298023224)
			r12 = fma(r6, W[7][2], r11)
			r11 = (r8 * W[9][1])
			r14 = (r13 + W[3][4])
			r13 = fma(r5, W[7][3], r12)
			r12 = fma(r6, W[6][2], r9)
			r9 = (r8 * W[8][1])
			r6 = fma(r10, W[9][2], r11)
			r11 = (r8 * W[11][1])
			r8 = fma(r14, W[7][4], r13)
			r13 = fma(r5, W[6][3], r12)
			r12 = (1.0 / r8)
			r8 = fma(r10, W[8][2], r9)
			r9 = fma(r7, W[9][3], r6)
			r6 = fma(r10, W[11][2], r11)
			r11 = fma(r14, W[6][4], r13)
			r13 = fma(r7, W[8][3], r8)
			r8 = (r9 + W[9][4])
			r9 = fma(r7, W[11][3], r6)
			r6 = (r13 + W[8][4])
			r13 = (r11 * r12)
			r12 = (r9 + W[11][4])
			r9 = (r13 * r12)
			r2 = r6
			r4 = r8
			r1 = r9
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

