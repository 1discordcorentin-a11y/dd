-- oink.industries
-- lua source: lua/zarev/vp/za0188/cmn_hit_strong__main_impact.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r6 = (r5 > 0.0)
			r12 = r5
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = mn(0.0, r4)
			r13 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r13 = 0
			end
			K[32] = r13
			if r6 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r5 + (-0.0))
			r5 = clamp(r14, 0.0, 1.0)
			r14 = r9
			if r10 then
				r15 = (r13 * D[8][1])
				r12 = r15
			end
			K[27] = r12
			if r10 then
				r12 = (r13 * D[9][1])
				K[30] = r12
			else
				K[30] = 0
			end
			K[10] = K[30]
			if r11 then
				r12 = (r8 * D[8][2])
				r15 = r12
			else
				r15 = 0
			end
			K[17] = r15
			if r11 then
				r15 = (r8 * D[9][2])
				r12 = r15
			else
				r12 = 0
			end
			K[36] = r12
			if r10 then
				r12 = (r13 * D[10][1])
				K[32] = r12
			end
			r12 = (r5 + r7)
			r7 = K[32]
			if r11 then
				r5 = (r8 * D[10][2])
				r2 = r5
			end
			K[8] = r2
			if (not r10) then
				K[27] = 0
			end
			if (not r11) then
				K[8] = 0
			end
			if (not r11) then
				K[36] = 0
			end
			if (not r11) then
				K[17] = 0
			end
			if r6 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[31] = r10
			if r6 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[19] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[25] = r14
			if (not r6) then
				K[25] = 0
			end
			if (not r6) then
				K[19] = 0
			end
			if (not r6) then
				K[31] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r11 = (r4 + r6)
			r9 = (r4 + r14)
			r10 = (r6 + r14)
			r2 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r5 = A.ScaleAttr[3]
			r8 = floor(r10)
			r10 = fma(r9, 0.5, (-0.5))
			r9 = (r6 * 2.0)
			r13 = floor(r9)
			r9 = (r3 + 0)
			r15 = (r3 >= 0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r8 < 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (r8 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = fma(r9, 0, 1)
			r18 = fma(r9, 0, 3.0099999904632568)
			r19 = fma(r9, 0, 1)
			r9 = (r13 < 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r17)
			r17 = (r9 + r8)
			r9 = (r3 + (-0.12999999523162842))
			r8 = (r13 > 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = (r14 * 2.0)
			r21 = floor(r8)
			r8 = fma(r9, (-0.86206896079233886), 1)
			r22 = (r3 >= 0.12999999523162842)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r9, (-2.3103448039616943), 3.0099999904632568)
			r24 = fma(r9, (-0.86206896079233886), 1)
			r9 = (0.0 - r20)
			r20 = (r9 + r13)
			r13 = fma(r16, (-1), 1)
			r9 = fma(r16, (-3.0099999904632568), 3.0099999904632568)
			r25 = fma(r16, (-1), 1)
			r26 = (0.0 - r23)
			r27 = fma(r16, r26, r16)
			r16 = (r2 * 0)
			r2 = (r21 < 0.0)
			r26 = (r2 and 1.0 or 0.0)
			r2 = (r11 * 0)
			r11 = (r21 > 0.0)
			r21 = (r11 and 1.0 or 0.0)
			r11 = (r10 * 0)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = fma(r16, 2.0, 0)
			r16 = fma(r2, 2.0, 0)
			r2 = fma(r15, r27, r13)
			r15 = (0.0 - r26)
			r26 = (r15 + r21)
			r21 = fma(r11, 2.0, 0)
			r11 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r28 = (0.0 - r3)
			r29 = fma(r23, r28, r23)
			r23 = fma(r18, r27, r9)
			r9 = fma(r19, r27, r25)
			r27 = (r20 * 1)
			r20 = (r26 * 1)
			r26 = A.ScaleAttr[2]
			r19 = fma(r24, r29, r2)
			r2 = fma(r22, r29, r23)
			r23 = A.ScaleAttr[4]
			r22 = fma(r8, r29, r9)
			r29 = (r10 * r27)
			r8 = (r17 * 1)
			r17 = fma(r3, 0.25, r19)
			r19 = fma(r3, 1, r2)
			r2 = fma(r3, 0.25, r22)
			r22 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r24 = fma(r29, (-2.0), r10)
			r10 = (r1 + D[2][4])
			r29 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r28 = (r16 * r20)
			r30 = (r27 * r11)
			r27 = (r12 * r17)
			r12 = (r21 * r8)
			r17 = (r20 * r15)
			r20 = (r10 * r10)
			r31 = (r8 * r13)
			r8 = (r19 * r26)
			r26 = (r2 * r5)
			r5 = fma(r28, (-2.0), r16)
			r16 = fma(r17, (-2.0), r15)
			r15 = (r20 * 0)
			r20 = fma(r12, (-2.0), r21)
			r12 = fma(r30, (-2.0), r11)
			r11 = fma(r31, (-2.0), r13)
			r31 = (r4 + (-0.5))
			r4 = (r14 + (-0.5))
			r14 = (r15 * 0.5)
			r13 = (r14 * (-1))
			r14 = (r15 * 0.5)
			r30 = (r14 * 0)
			r14 = (r6 + (-0.5))
			r6 = (r15 * 0.5)
			r15 = (r6 * 0)
			r6 = fma(r10, r22, r15)
			r22 = fma(r10, r3, r13)
			r13 = fma(r4, 6.2831854820251465, r11)
			r11 = fma(r14, 6.2831854820251465, r16)
			r14 = fma(r31, 6.2831854820251465, r12)
			r12 = fma(r10, r9, r30)
			r9 = fma(r6, r23, r29)
			r29 = fma(r22, r23, r25)
			r22 = fma(r20, r1, r13)
			r13 = fma(r5, r1, r11)
			r11 = fma(r24, r1, r14)
			K[11] = (r27 * D[3][2])
			r27 = (r9 * D[4][1])
			r24 = (r9 * D[5][1])
			r1 = fma(r12, r23, r18)
			K[23] = (r8 * D[3][3])
			r8 = cos(r13)
			r23 = fma(r29, D[4][2], r27)
			r27 = sin(r11)
			r12 = cos(r11)
			r11 = (r9 * D[6][1])
			r9 = cos(r22)
			r18 = sin(r22)
			r22 = fma(r29, D[5][2], r24)
			r24 = fma(r1, D[4][3], r23)
			r23 = fma(r29, D[6][2], r11)
			r11 = fma(r1, D[5][3], r22)
			K[7] = sin(r13)
			K[33] = (r26 * D[3][4])
			r26 = (r27 * r9)
			K[35] = (r24 + D[4][4])
			r24 = (r9 * r12)
			K[12] = (r8 * r9)
			K[13] = (r11 + D[5][4])
			r11 = (r18 * r12)
			r9 = (0.0 - W[17][1])
			r13 = (K[35] + r9)
			r9 = fma(r1, D[6][3], r23)
			r23 = (r27 * r18)
			r1 = (0.0 - W[17][2])
			r22 = (K[13] + r1)
			K[21] = (r27 * r8)
			r27 = (0.0 - r11)
			K[15] = fma(K[7], r26, r27)
			r27 = (r13 * r13)
			K[20] = (r9 + D[6][4])
			K[18] = (r8 * r18)
			K[14] = (r8 * r12)
			K[28] = fma(K[7], r23, r24)
			K[29] = fma(K[7], r24, r23)
			r24 = (0.0 - r26)
			K[34] = fma(K[7], r11, r24)
			r11 = fma(r22, r22, r27)
			r22 = (0.0 - W[17][3])
			r27 = (K[20] + r22)
			r22 = fma(r27, r27, r11)
			r27 = sqrt(r22)
			K[24] = (r27 > 15)
			r22 = r27
			if K[24] then
				r7 = 100
			end
			r11 = r7
			if K[24] then
				r24 = (1.0 / r7)
				r11 = r24
			end
			r24 = mn(r27, 15)
			if K[24] then
				r7 = mx(r27, 100)
				r22 = r7
			end
			K[16] = (r24 * 0.066666666666666666)
			K[22] = (0.0 - K[35])
			if K[24] then
				r24 = (r22 * r11)
				K[10] = r24
			end
			K[26] = (0.0 - K[13])
			K[9] = (0.0 - K[20])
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[11] * r6)
			r6 = (K[23] * r8)
			r8 = (K[33] * r7)
			r7 = (r6 * K[15])
			r9 = (0.0 * r6)
			r10 = (r6 * K[21])
			r11 = (r6 * K[28])
			r6 = fma(r5, K[12], r7)
			r7 = fma(r5, K[18], r11)
			r11 = fma(0.0, r5, r9)
			r9 = (0.0 - r5)
			r5 = fma(K[7], r9, r10)
			r10 = fma(r8, K[29], r6)
			r6 = fma(K[34], r8, r7)
			r7 = fma(0.0, r8, r11)
			r11 = fma(K[14], r8, r5)
			r8 = (0.0 + r10)
			r10 = (0.0 + r6)
			r6 = (r8 * K[27])
			r5 = (r8 * K[32])
			r9 = (r8 * K[30])
			r8 = (0.0 + r11)
			r11 = fma(r10, K[17], r6)
			r6 = fma(r10, K[36], r9)
			r9 = fma(r10, K[8], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r8, K[31], r11)
			r11 = fma(r8, K[19], r6)
			r6 = fma(r8, K[25], r9)
			r8 = fma(K[35], r5, r7)
			r7 = fma(K[13], r5, r11)
			r11 = (K[22] + r8)
			r8 = fma(K[20], r5, r6)
			r6 = (K[26] + r7)
			r7 = fma(r11, K[16], K[35])
			r5 = r7
			if K[24] then
				r7 = fma(r11, K[10], K[35])
				r5 = r7
			end
			r7 = (K[9] + r8)
			r8 = fma(r6, K[16], K[13])
			r11 = r8
			if K[24] then
				r8 = fma(r6, K[10], K[13])
				r11 = r8
			end
			r8 = (r5 * W[0][1])
			r6 = fma(r7, K[16], K[20])
			r9 = r6
			if K[24] then
				r6 = fma(r7, K[10], K[20])
				r9 = r6
			end
			r6 = (r5 * W[1][1])
			r7 = fma(r11, W[0][2], r8)
			r8 = (r5 * W[2][1])
			r10 = fma(r11, W[1][2], r6)
			r6 = fma(r9, W[0][3], r7)
			r7 = fma(r11, W[2][2], r8)
			r8 = fma(r9, W[1][3], r10)
			r10 = (r6 + W[0][4])
			r6 = fma(r9, W[2][3], r7)
			r7 = (r8 + W[1][4])
			r8 = (r6 + W[2][4])
			r6 = (r5 * W[9][1])
			r12 = fma(r11, W[9][2], r6)
			r6 = fma(r9, W[9][3], r12)
			r12 = (r8 + 0.25)
			r8 = (r5 * W[11][1])
			r13 = (r5 * W[8][1])
			r14 = fma(r11, W[11][2], r8)
			r8 = (r10 * W[7][1])
			r15 = fma(r9, W[11][3], r14)
			r14 = (r5 * W[3][1])
			r5 = fma(r7, W[7][2], r8)
			r8 = fma(r11, W[8][2], r13)
			r13 = fma(r11, W[3][2], r14)
			r14 = fma(r12, W[7][3], r5)
			r5 = fma(r9, W[3][3], r13)
			r13 = (r10 * W[6][1])
			r10 = (r5 + W[3][4])
			r5 = fma(r7, W[6][2], r13)
			r13 = fma(r10, W[7][4], r14)
			r14 = (1.0 / r13)
			r13 = fma(r12, W[6][3], r5)
			r5 = fma(r9, W[8][3], r8)
			r8 = fma(r10, W[6][4], r13)
			r13 = (r8 * r14)
			r14 = (r15 + W[11][4])
			r15 = (r5 + W[8][4])
			r5 = (r6 + W[9][4])
			r6 = (r14 * r13)
			r4 = r15
			r2 = r5
			r1 = r6
			r3 = r14
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

