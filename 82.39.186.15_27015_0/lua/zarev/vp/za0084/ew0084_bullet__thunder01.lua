-- oink.industries
-- lua source: lua/zarev/vp/za0084/ew0084_bullet__thunder01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r7)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r10 = (r5 > 0.0)
			r5 = sqrt(r9)
			r11 = (r6 > 0.0)
			r6 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = (r5 > 0.0)
			r5 = r7
			if r11 then
				r7 = rsq(r8)
				r8 = r7
			else
				r8 = 0
			end
			r7 = r8
			if (not r10) then
				r5 = 0
			end
			K[25] = r5
			r8 = (r6 + (-0.0))
			r6 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[11] = r7
			if r12 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r10 then
				r9 = (r5 * D[8][1])
				K[30] = r9
			else
				K[30] = 0
			end
			if r10 then
				r9 = (r5 * D[9][1])
				K[17] = r9
			else
				K[17] = 0
			end
			if r11 then
				r9 = (r7 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			K[9] = r13
			if r11 then
				r13 = (r7 * D[9][2])
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r6 + r2)
			K[18] = r9
			if r10 then
				r10 = (r5 * D[10][1])
				K[25] = r10
			end
			if r11 then
				r10 = (r7 * D[10][2])
				K[11] = r10
			end
			if (not r11) then
				K[18] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r12) then
				r8 = 0
			end
			K[14] = r8
			if r12 then
				r11 = (r8 * D[8][3])
				K[19] = r11
			else
				K[19] = 0
			end
			if r12 then
				r11 = (r8 * D[9][3])
				K[23] = r11
			else
				K[23] = 0
			end
			if r12 then
				r12 = (r8 * D[10][3])
				K[14] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r8 = (r4 * 2.0)
			r11 = floor(r8)
			r8 = (r12 * 2.0)
			r10 = floor(r8)
			r8 = A.RandomAttr[3]
			r7 = (r11 > 0.0)
			r5 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r9 = (r3 >= 0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (r11 < 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.68999999761581421))
			r2 = (r10 > 0.0)
			r14 = (r2 and 1.0 or 0.0)
			r2 = (r10 < 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = fma(r7, 0.36231884183164553, 1)
			r15 = fma(r7, (-0.58405796888620254), 1)
			r16 = fma(r7, 0.76811590321898771, 1)
			r7 = (r8 * 2.0)
			r17 = fma(r9, 0.9032257072139116, 1.25)
			r18 = (0.0 - r10)
			r10 = (r14 + r18)
			r14 = floor(r7)
			r7 = (r4 + r12)
			r18 = (r12 + r8)
			r19 = (r4 + r8)
			r20 = fma(r9, (-0.70000001922730459), 0.59700000286102295)
			r21 = fma(r9, 2.5806449876243454, 1.5299999713897705)
			r9 = fma(r7, 0.5, (-0.5))
			r7 = fma(r18, 0.5, (-0.5))
			r18 = (0.0 - r11)
			r11 = (r5 + r18)
			r5 = (r14 > 0.0)
			r18 = (r5 and 1.0 or 0.0)
			r5 = (r9 * 0)
			r9 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = (r14 < 0.0)
			r14 = (r24 and 1.0 or 0.0)
			r24 = fma(r19, 0.5, (-0.5))
			r19 = (r3 >= 0.68999999761581421)
			r25 = (r19 and 1.0 or 0.0)
			r19 = (r7 * 0)
			r7 = (0.0 - r14)
			r14 = (r18 + r7)
			r18 = fma(r6, (-1), 1)
			r7 = fma(r6, (-1), 1)
			r26 = fma(r6, (-1), 1)
			r27 = (r24 * 0)
			r24 = (0.0 - r25)
			r28 = fma(r6, r24, r6)
			r24 = fma(r19, 2.0, 0)
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = (r14 * 1)
			r14 = fma(r5, 2.0, 0)
			r5 = fma(r27, 2.0, 0)
			r27 = fma(r2, r28, r18)
			r18 = fma(r15, r28, r7)
			r15 = (0.0 - r3)
			r7 = fma(r25, r15, r25)
			r25 = (r24 * r19)
			r15 = (r10 * 0)
			r10 = (r11 * 1)
			r11 = (r19 * r22)
			r19 = fma(r7, r20, r18)
			r20 = fma(r16, r28, r26)
			r28 = A.ScaleAttr[2]
			r26 = fma(r25, (-2.0), r24)
			r25 = (r15 * r9)
			r24 = (r10 * r23)
			r16 = (r14 * r15)
			r15 = fma(r11, (-2.0), r22)
			r22 = fma(r7, r17, r27)
			r27 = fma(r25, (-2.0), r9)
			r25 = fma(r24, (-2.0), r23)
			r23 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = fma(r16, (-2.0), r14)
			r14 = (r5 * r10)
			r10 = (r8 + (-0.5))
			r8 = A.ScaleAttr[3]
			r16 = fma(r23, 2.0943951606750488, r27)
			r23 = fma(r4, 2.0943951606750488, r15)
			r4 = fma(r14, (-2.0), r5)
			r5 = fma(r10, 1.5707963705062866, r25)
			r10 = fma(r7, r21, r20)
			r20 = A.ScaleAttr[4]
			r21 = (r1 + D[2][4])
			r7 = fma(r12, r1, r16)
			r16 = fma(r26, r1, r23)
			r26 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r25 = fma(r4, r1, r5)
			r1 = fma(r3, 0.37999999523162842, r19)
			r19 = fma(r3, 2.3299999237060547, r10)
			r10 = (r21 * r21)
			K[10] = sin(r7)
			r5 = sin(r25)
			r4 = cos(r25)
			r25 = (r10 * 0)
			r10 = cos(r16)
			r14 = sin(r16)
			r16 = fma(r3, 1.5299999713897705, r22)
			r3 = (r1 * r28)
			r28 = (r25 * 0.5)
			r1 = (r28 * 0)
			r28 = (r25 * 0.5)
			r22 = (r28 * (-1))
			r28 = (r25 * 0.5)
			r25 = (r28 * 0)
			r28 = (r19 * r8)
			K[12] = (r3 * D[3][3])
			r3 = cos(r7)
			r7 = (r4 * r14)
			r19 = (r5 * r10)
			r8 = (r13 * r16)
			r16 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r27 = fma(r21, r26, r1)
			K[28] = (r28 * D[3][4])
			r28 = (r10 * r4)
			r26 = (0.0 - r19)
			K[13] = fma(K[10], r7, r26)
			K[15] = (r8 * D[3][2])
			r8 = fma(r21, r23, r22)
			r23 = (r5 * r14)
			r22 = fma(r21, r12, r25)
			K[29] = (r3 * r4)
			K[20] = fma(K[10], r23, r28)
			K[7] = fma(K[10], r28, r23)
			K[27] = (r3 * r5)
			K[8] = (r3 * r14)
			r14 = (0.0 - r7)
			K[26] = fma(K[10], r19, r14)
			r14 = fma(r27, r20, r16)
			r16 = fma(r22, r20, r15)
			r22 = fma(r8, r20, r13)
			K[16] = (r3 * r10)
			r10 = (r14 * D[4][1])
			r3 = (r14 * D[6][1])
			r8 = (r14 * D[5][1])
			r14 = fma(r22, D[4][2], r10)
			r10 = fma(r22, D[6][2], r3)
			r3 = fma(r22, D[5][2], r8)
			r8 = fma(r16, D[4][3], r14)
			r14 = fma(r16, D[6][3], r10)
			r10 = fma(r16, D[5][3], r3)
			K[22] = (r8 + D[4][4])
			K[24] = (r14 + D[6][4])
			K[21] = (r10 + D[5][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r5)
			r5 = (r6 * K[13])
			r9 = (K[28] * r7)
			r7 = (K[15] * r8)
			r8 = (r6 * K[29])
			r10 = fma(r7, K[20], r5)
			r5 = (r6 * K[7])
			r11 = (0.0 * r6)
			r6 = fma(r7, K[27], r8)
			r8 = fma(r9, K[8], r10)
			r10 = fma(r7, K[26], r5)
			r5 = (0.0 - r9)
			r12 = fma(K[10], r5, r6)
			r6 = (0.0 + r8)
			r8 = fma(0.0, r7, r11)
			r11 = (0.0 + r12)
			r12 = (r6 * K[30])
			r7 = fma(K[16], r9, r10)
			r10 = fma(0.0, r9, r8)
			r8 = (r6 * K[17])
			r9 = (r6 * K[25])
			r6 = fma(r11, K[9], r12)
			r12 = (0.0 + r7)
			r7 = fma(r11, K[18], r8)
			r8 = fma(r11, K[11], r9)
			r9 = fma(r12, K[19], r6)
			r6 = (r10 + 1.0)
			r10 = fma(r12, K[14], r8)
			r8 = fma(r12, K[23], r7)
			r12 = fma(K[22], r6, r9)
			r9 = fma(K[24], r6, r10)
			r10 = fma(K[21], r6, r8)
			r6 = (r12 * W[10][1])
			r8 = (r12 * W[9][1])
			r7 = (r12 * W[8][1])
			r11 = (r12 * W[11][1])
			r12 = fma(r10, W[10][2], r6)
			r6 = fma(r10, W[9][2], r8)
			r8 = fma(r10, W[8][2], r7)
			r7 = fma(r10, W[11][2], r11)
			r11 = fma(r9, W[10][3], r12)
			r12 = fma(r9, W[9][3], r6)
			r6 = fma(r9, W[8][3], r8)
			r8 = fma(r9, W[11][3], r7)
			r9 = (r11 + W[10][4])
			r11 = (r12 + W[9][4])
			r12 = (r6 + W[8][4])
			r6 = (r8 + W[11][4])
			r4 = r12
			r3 = r11
			r1 = r9
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

