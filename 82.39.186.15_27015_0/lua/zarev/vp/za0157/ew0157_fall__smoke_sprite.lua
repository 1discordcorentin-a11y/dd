-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_fall__smoke_sprite.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.ScaleAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = A.RandomAttr[1]
			r17 = fma(r7, r7, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r17)
			K[12] = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			K[11] = sqrt(r17)
			r18 = (K[12] > 0.0)
			r19 = (r14 > 0.0)
			r14 = mn(0.0, r13)
			r13 = (r14 + (-0.0))
			r14 = clamp(r13, 0.0, 1.0)
			r13 = r16
			r20 = r17
			if r18 then
				r21 = rsq(r15)
				r15 = r21
			else
				r15 = 0
			end
			r21 = r15
			if (not r18) then
				r21 = 0
			end
			r15 = r21
			if r19 then
				r22 = rsq(r16)
				r13 = r22
			end
			r22 = r13
			r16 = (K[11] > 0.0)
			r23 = (r14 + r12)
			if r16 then
				r14 = rsq(r17)
				r20 = r14
			end
			if r18 then
				r14 = (r21 * r4)
				r17 = r14
			else
				r17 = 0
			end
			if r18 then
				r14 = (r21 * r6)
				r12 = r14
			else
				r12 = 0
			end
			if r19 then
				r14 = (r13 * r2)
				r24 = r14
			else
				r24 = 0
			end
			r14 = r24
			if r19 then
				r24 = (r13 * r7)
				r25 = r24
			else
				r25 = 0
			end
			if r19 then
				r24 = (r13 * r10)
				r13 = r24
			else
				r13 = 0
			end
			if r18 then
				r18 = (r21 * r9)
				r15 = r18
			end
			if (not r19) then
				r14 = 0
			end
			if (not r16) then
				r22 = 0
			end
			r19 = r22
			if r16 then
				r22 = (r20 * r5)
				r18 = r22
			else
				r18 = 0
			end
			r22 = r18
			if r16 then
				r18 = (r20 * r8)
				r21 = r18
			else
				r21 = 0
			end
			r18 = r21
			if r16 then
				r21 = (r20 * r11)
				r19 = r21
			end
			if (not r16) then
				r18 = 0
			end
			if (not r16) then
				r22 = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.ScaleAttr[4]
			r21 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r26 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r1 + D[2][4])
			r1 = (r3 + 0)
			r30 = fma(r1, 3.1333332008785724, 0.40000000596046448)
			r31 = fma(r1, 3.1333332008785724, 0.40000000596046448)
			r1 = (r3 + (-0.15000000596046448))
			r32 = (r29 * (-0.029146317580716615))
			r33 = exp2(r32)
			r32 = fma((-49.498363421199251), r33, 49.498363421199251)
			r33 = (0.0 - r32)
			r32 = (r29 + r33)
			r33 = (r32 * 50.000047683761295)
			r32 = (r33 * 2.9999999242136255e-05)
			r33 = (r32 * 0)
			r34 = (r32 * 1)
			r35 = (r32 * 0)
			r32 = (r34 * r12)
			r12 = (r3 + (-0.37000000476837158))
			r36 = (r34 * r25)
			r25 = (r34 * r18)
			r34 = fma(1.5909092079016793, r1, 0.87000000476837158)
			r18 = fma(1.5909092079016793, r1, 0.87000000476837158)
			r1 = fma(r33, r17, r32)
			r32 = fma(0.47619040410624919, r12, 1.2200000286102295)
			r17 = fma(0.47619040410624919, r12, 1.2200000286102295)
			r12 = fma(r33, r14, r36)
			r36 = fma(r33, r22, r25)
			r25 = (r3 >= 0)
			r22 = (r25 and 1.0 or 0.0)
			r25 = fma(r35, r15, r1)
			r1 = (r3 >= 0.15000000596046448)
			r15 = (r1 and 1.0 or 0.0)
			r1 = (r29 * (-0.029146317580716615))
			r29 = exp2(r1)
			r1 = fma(r29, (-50.000047683761295), 50.000047683761295)
			r29 = fma(r35, r13, r12)
			r13 = fma(r1, r21, r25)
			r25 = fma(r22, (-0.40000000596046448), 0.40000000596046448)
			r21 = fma(r22, (-0.40000000596046448), 0.40000000596046448)
			r12 = fma(r35, r19, r36)
			r36 = (0.0 - r15)
			r19 = fma(r22, r36, r22)
			r22 = fma(r1, r20, r29)
			r29 = A.EmtMat0Attr[4]
			r20 = fma(r13, r16, r26)
			r26 = (r3 >= 0.37000000476837158)
			r13 = (r26 and 1.0 or 0.0)
			r26 = fma(r1, r24, r12)
			r12 = A.EmtMat1Attr[4]
			r1 = fma(r30, r19, r25)
			r30 = fma(r22, r16, r27)
			r22 = (r20 * r4)
			r4 = (r20 * r6)
			r6 = A.ScaleAttr[2]
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (0.0 - r13)
			r25 = fma(r15, r27, r15)
			r15 = fma(r31, r19, r21)
			r31 = A.EmtMat2Attr[4]
			r19 = fma(r26, r16, r28)
			r16 = fma(r30, r2, r22)
			r2 = fma(r30, r7, r4)
			r7 = fma(r34, r25, r1)
			r34 = (0.0 - r3)
			r1 = fma(r13, r34, r13)
			r34 = (r20 * r9)
			r20 = fma(r18, r25, r15)
			r18 = fma(r19, r5, r16)
			r5 = fma(r19, r8, r2)
			r2 = fma(r32, r1, r7)
			r7 = fma(r30, r10, r34)
			r10 = fma(r17, r1, r20)
			K[13] = (r18 + r29)
			K[8] = (r5 + r12)
			r5 = fma(r3, 1.5199999809265137, r2)
			r2 = fma(r19, r11, r7)
			r7 = fma(r3, 1.5199999809265137, r10)
			r10 = (0.0 - W[17][1])
			r3 = (K[13] + r10)
			r10 = (0.0 - W[17][2])
			r19 = (K[8] + r10)
			r10 = (r23 * r5)
			K[10] = (r2 + r31)
			r2 = (r7 * r6)
			r7 = (r3 * r3)
			K[7] = (r10 * D[3][2])
			K[14] = (r2 * D[3][3])
			r2 = fma(r19, r19, r7)
			r7 = (0.0 - W[17][3])
			r19 = (K[10] + r7)
			r7 = fma(r19, r19, r2)
			r2 = sqrt(r7)
			r7 = mn(r2, 3)
			K[9] = (r7 * 0.33333333333333331)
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
			r4 = 0
			r3 = 1
		else
			r5 = i2f(vid)
			r6 = K[11]
			r7 = K[12]
			r8 = band(f2i(r5), 1)
			r9 = (r8 ~= 0)
			r8 = band(f2i(r5), 2)
			r5 = (r8 ~= 0)
			if r9 then
				r6 = 0.5
			end
			r8 = r6
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r9) then
				r8 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = (K[7] * r5)
			r5 = fma(0.5, 0, r6)
			r6 = (r8 * W[12][1])
			r9 = (K[14] * r5)
			r5 = (r8 * W[13][1])
			r7 = (r8 * W[14][1])
			r8 = fma(r9, W[12][2], r6)
			r6 = fma(r9, W[13][2], r5)
			r5 = fma(r9, W[14][2], r7)
			r9 = fma(0.0, W[12][3], r8)
			r8 = fma(0.0, W[13][3], r6)
			r6 = fma(0.0, W[14][3], r5)
			r5 = (r9 + W[12][4])
			r9 = (r8 + W[13][4])
			r8 = (r6 + W[14][4])
			r6 = fma(r5, K[9], K[13])
			r5 = fma(r9, K[9], K[8])
			r9 = fma(r8, K[9], K[10])
			r8 = (r6 * W[0][1])
			r7 = (r6 * W[1][1])
			r10 = (r6 * W[2][1])
			r11 = (r6 * W[9][1])
			r12 = fma(r5, W[0][2], r8)
			r8 = fma(r5, W[1][2], r7)
			r7 = fma(r5, W[2][2], r10)
			r10 = (r6 * W[3][1])
			r13 = fma(r5, W[9][2], r11)
			r11 = fma(r9, W[0][3], r12)
			r12 = fma(r9, W[1][3], r8)
			r8 = fma(r9, W[2][3], r7)
			r7 = fma(r5, W[3][2], r10)
			r10 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r8 + W[2][4])
			r8 = fma(r9, W[3][3], r7)
			r7 = (r10 * W[7][1])
			r14 = (r10 * W[6][1])
			r10 = (r12 + 0.40000000596046448)
			r12 = (r8 + W[3][4])
			r8 = fma(r11, W[7][2], r7)
			r7 = fma(r11, W[6][2], r14)
			r11 = (r6 * W[8][1])
			r14 = (r6 * W[11][1])
			r6 = fma(r10, W[7][3], r8)
			r8 = fma(r10, W[6][3], r7)
			r7 = fma(r5, W[8][2], r11)
			r11 = fma(r9, W[9][3], r13)
			r13 = fma(r5, W[11][2], r14)
			r14 = fma(r12, W[7][4], r6)
			r6 = fma(r12, W[6][4], r8)
			r8 = (1.0 / r14)
			r14 = fma(r9, W[8][3], r7)
			r7 = (r11 + W[9][4])
			r11 = fma(r9, W[11][3], r13)
			r9 = (r14 + W[8][4])
			r14 = (r11 + W[11][4])
			r11 = (r6 * r8)
			r6 = (r11 * r14)
			r2 = r9
			r4 = r7
			r1 = r6
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

