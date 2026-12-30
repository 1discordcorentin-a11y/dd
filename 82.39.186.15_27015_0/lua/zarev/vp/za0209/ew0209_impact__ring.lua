-- oink.industries
-- lua source: lua/zarev/vp/za0209/ew0209_impact__ring.lua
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
			K[17] = r2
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
				K[16] = r10
			else
				K[16] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[29] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[25] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[17] = r11
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[29] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[24] = r5
			if r9 then
				r12 = (r5 * D[8][3])
				K[10] = r12
			else
				K[10] = 0
			end
			if r9 then
				r12 = (r5 * D[9][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r9 = (r5 * D[10][3])
				K[24] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r5 = A.RandomAttr[2]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r9 * 2.0)
			r2 = (r5 * 2.0)
			r13 = floor(r12)
			r12 = floor(r2)
			r2 = (r3 + 0)
			r10 = fma(r2, 3.7480866747405042, 0.46182000637054443)
			r7 = fma(r2, 3.7480866747405042, 0.46182000637054443)
			r8 = (r13 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = fma(r2, 3.7480866747405042, 0.46182000637054443)
			r2 = (r13 > 0.0)
			r13 = (r2 and 1.0 or 0.0)
			r2 = (r11 < 0.0)
			r15 = (r2 and 1.0 or 0.0)
			r2 = (r11 > 0.0)
			r11 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r14)
			r14 = (r2 + r13)
			r13 = (r5 + r9)
			r2 = (r4 + r5)
			r16 = (0.0 - r15)
			r15 = (r16 + r11)
			r16 = (r3 + (-0.23000000417232513))
			r11 = (r3 + (-0.5899999737739563))
			r17 = (r12 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r13, 0.5, (-0.5))
			r13 = (r12 > 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = fma(r2, 0.5, (-0.5))
			r2 = fma(r16, 2.3732227104146584, 1.3238799571990967)
			r19 = fma(r16, 2.3732227104146584, 1.3238799571990967)
			r20 = fma(r16, 2.3732227104146584, 1.3238799571990967)
			r16 = fma(0.78478028929766686, r11, 2.1782400608062744)
			r21 = fma(0.78478028929766686, r11, 2.1782400608062744)
			r22 = fma(0.78478028929766686, r11, 2.1782400608062744)
			r11 = (0.0 - r18)
			r18 = (r11 + r12)
			r12 = (r4 + r9)
			r11 = (r3 >= 0)
			r23 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.23000000417232513)
			r24 = (r11 and 1.0 or 0.0)
			r11 = (r17 * 0)
			r17 = (r13 * 0)
			r13 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = fma(r12, 0.5, (-0.5))
			r12 = fma(r23, (-0.46182000637054443), 0.46182000637054443)
			r28 = fma(r23, (-0.46182000637054443), 0.46182000637054443)
			r29 = fma(r23, (-0.46182000637054443), 0.46182000637054443)
			r30 = (0.0 - r24)
			r31 = fma(r23, r30, r23)
			r23 = fma(r11, 2.0, 0.052359879016876221)
			r11 = (r27 * 0)
			r27 = (r3 >= 0.5899999737739563)
			r30 = (r27 and 1.0 or 0.0)
			r27 = fma(r17, 2.0, 0)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r10, r31, r12)
			r10 = fma(r8, r31, r29)
			r8 = (r18 * 0)
			r18 = (0.0 - r30)
			r29 = fma(r24, r18, r24)
			r18 = fma(r11, 2.0, 0)
			r11 = (0.0 - r3)
			r24 = fma(r30, r11, r30)
			r30 = fma(r7, r31, r28)
			r31 = (r14 * 0)
			r14 = fma(r20, r29, r10)
			r10 = (r27 * r8)
			r20 = (r15 * 0)
			r15 = fma(r2, r29, r17)
			r17 = fma(r19, r29, r30)
			r29 = (r23 * r31)
			r30 = fma(r22, r24, r14)
			r22 = A.ScaleAttr[2]
			r14 = fma(r10, (-2.0), r27)
			r10 = (r8 * r13)
			r8 = (r20 * r26)
			r27 = (r31 * r25)
			r31 = fma(r16, r24, r15)
			r15 = fma(r21, r24, r17)
			r17 = fma(r29, (-2.0), r23)
			r29 = fma(r10, (-2.0), r13)
			r10 = A.ScaleAttr[3]
			r13 = fma(r8, (-2.0), r26)
			r8 = (r18 * r20)
			r20 = fma(r27, (-2.0), r25)
			r27 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r5 + (-0.5))
			r5 = fma(r8, (-2.0), r18)
			r18 = fma(r27, 1.0471975803375244, r29)
			r29 = A.ScaleAttr[4]
			r27 = fma(r4, 1.0471975803375244, r13)
			r4 = fma(r9, 1.0471975803375244, r20)
			r9 = fma(r3, 2.5, r15)
			r15 = (r1 + D[2][4])
			r20 = fma(r3, 2.5, r31)
			r31 = fma(r14, r1, r18)
			r14 = fma(r5, r1, r27)
			r27 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r13 = fma(r17, r1, r4)
			r4 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r8 = (r9 * r22)
			r9 = fma(r3, 2.5, r30)
			r3 = sin(r14)
			K[11] = (r8 * D[3][3])
			r8 = cos(r14)
			r14 = cos(r31)
			r30 = sin(r31)
			r31 = (r6 * r20)
			r20 = cos(r13)
			r6 = sin(r13)
			r13 = (r9 * r10)
			K[19] = (r31 * D[3][2])
			r31 = (r15 * (-0.029146317580716615))
			r9 = exp2(r31)
			r31 = fma((-49.498363421199251), r9, 49.498363421199251)
			r9 = (0.0 - r31)
			r31 = (r15 + r9)
			r9 = (r31 * 50.000047683761295)
			r31 = (r9 * 0)
			r9 = (r31 * 0)
			r10 = (r31 * (-1))
			r22 = (r31 * 0)
			r31 = (r15 * (-0.029146317580716615))
			r15 = exp2(r31)
			r31 = fma(r15, (-50.000047683761295), 50.000047683761295)
			r15 = fma(r31, r27, r9)
			K[12] = (0.0 - r3)
			K[28] = (r8 * r20)
			K[9] = (r8 * r14)
			r9 = (r30 * r6)
			r27 = (r14 * r20)
			K[14] = (r13 * D[3][4])
			r13 = fma(r31, r5, r10)
			r5 = (r30 * r20)
			K[13] = fma(r3, r27, r9)
			r20 = (r14 * r6)
			K[21] = (r8 * r6)
			K[22] = (r8 * r30)
			r30 = fma(r15, r29, r4)
			r15 = (0.0 - r5)
			K[18] = fma(r3, r20, r15)
			r15 = (0.0 - r20)
			K[20] = fma(r3, r5, r15)
			r15 = fma(r31, r18, r22)
			r22 = fma(r13, r29, r17)
			K[26] = fma(r3, r9, r27)
			r9 = (r30 * D[4][1])
			r27 = (r30 * D[6][1])
			r3 = fma(r15, r29, r1)
			r1 = (r30 * D[5][1])
			r30 = fma(r22, D[4][2], r9)
			r9 = fma(r22, D[5][2], r1)
			r1 = fma(r3, D[4][3], r30)
			r30 = fma(r22, D[6][2], r27)
			r27 = fma(r3, D[5][3], r9)
			K[23] = (r1 + D[4][4])
			r1 = fma(r3, D[6][3], r30)
			K[15] = (r27 + D[5][4])
			K[7] = (r1 + D[6][4])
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
			r5 = (K[11] * r8)
			r8 = (K[19] * r6)
			r6 = (r5 * K[12])
			r9 = fma(r8, K[28], r6)
			r6 = (r5 * K[9])
			r10 = (K[14] * r7)
			r7 = fma(r8, K[13], r6)
			r6 = fma(K[21], r10, r9)
			r9 = (r5 * K[22])
			r11 = fma(K[18], r10, r7)
			r7 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[20], r9)
			r9 = (0.0 + r11)
			r11 = (r7 * K[30])
			r12 = fma(0.0, r8, r6)
			r8 = fma(K[26], r10, r5)
			r5 = fma(r9, K[29], r11)
			r11 = (r7 * K[16])
			r6 = fma(0.0, r10, r12)
			r10 = (0.0 + r8)
			r8 = (r7 * K[8])
			r7 = fma(r9, K[25], r11)
			r11 = fma(r10, K[10], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r9, K[17], r8)
			r8 = fma(r10, K[27], r7)
			r7 = fma(K[23], r5, r11)
			r11 = fma(r10, K[24], r6)
			r6 = fma(K[15], r5, r8)
			r8 = (r7 * W[0][1])
			r10 = (r7 * W[9][1])
			r9 = fma(K[7], r5, r11)
			r5 = (r7 * W[1][1])
			r11 = (r7 * W[2][1])
			r12 = fma(r6, W[0][2], r8)
			r8 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[1][2], r5)
			r5 = fma(r6, W[2][2], r11)
			r11 = (r7 * W[3][1])
			r13 = fma(r9, W[0][3], r12)
			r12 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[1][3], r10)
			r10 = fma(r9, W[2][3], r5)
			r5 = fma(r6, W[3][2], r11)
			r11 = (r13 + W[0][4])
			r13 = (r12 + W[9][4])
			r12 = (r8 + W[1][4])
			r8 = (r10 + W[2][4])
			r10 = fma(r9, W[3][3], r5)
			r5 = (r11 * W[7][1])
			r14 = (r11 * W[6][1])
			r11 = (r8 + 0.075000002980232239)
			r8 = (r10 + W[3][4])
			r10 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r14)
			r14 = (r7 * W[11][1])
			r12 = (r7 * W[8][1])
			r7 = fma(r11, W[7][3], r10)
			r10 = fma(r11, W[6][3], r5)
			r5 = fma(r6, W[11][2], r14)
			r14 = fma(r6, W[8][2], r12)
			r6 = fma(r8, W[7][4], r7)
			r7 = fma(r8, W[6][4], r10)
			r8 = (1.0 / r6)
			r6 = fma(r9, W[11][3], r5)
			r5 = fma(r9, W[8][3], r14)
			r14 = (r6 + W[11][4])
			r6 = (r5 + W[8][4])
			r5 = (r7 * r8)
			r7 = (r5 * r14)
			r3 = r6
			r4 = r13
			r1 = r7
			r2 = r14
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

