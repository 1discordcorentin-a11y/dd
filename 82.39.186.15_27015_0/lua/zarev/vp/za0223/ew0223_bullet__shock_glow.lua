-- oink.industries
-- lua source: lua/zarev/vp/za0223/ew0223_bullet__shock_glow.lua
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r1 < 0.0010000000474974513)
			r12 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r14 = A.EmtMat0Attr[3]
			r15 = A.EmtMat1Attr[1]
			r16 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r18 = ((-0.014499555797527194) * r7)
			r19 = exp2(r18)
			r18 = fma((-99.499256401085219), r19, 99.499256401085219)
			r19 = (0.0 - r18)
			r18 = (r19 + r7)
			r19 = (r18 * 100.00009536752259)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = ((-0.014499555797527194) * r7)
			r7 = exp2(r18)
			r18 = fma(r7, (-100.00009536752259), 100.00009536752259)
			r7 = fma(r18, r5, r19)
			r19 = fma(r18, r2, r20)
			r20 = fma(r18, r6, r21)
			r21 = (r1 * (-0.014499555797527194))
			r18 = exp2(r21)
			r21 = fma((-99.499256401085219), r18, 99.499256401085219)
			r18 = (0.0 - r21)
			r21 = (r1 + r18)
			r18 = (r21 * 100.00009536752259)
			r21 = (r18 * 0)
			r18 = (r21 * 0)
			r22 = (r21 * (-1))
			r23 = (r21 * 0)
			r21 = (r1 * (-0.014499555797527194))
			r1 = exp2(r21)
			r21 = fma(r1, (-100.00009536752259), 100.00009536752259)
			r1 = fma(r21, r2, r22)
			r22 = fma(r21, r6, r23)
			r23 = fma(r21, r5, r18)
			r21 = r23
			r23 = r1
			r1 = r22
			if r11 then
				r11 = (r5 * r5)
				r22 = fma(r2, r2, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r5)
				r5 = (r22 * r2)
				r2 = (r22 * r6)
				r22 = fma(r11, (-0.0010000000474974513), r7)
				r11 = fma(r5, (-0.0010000000474974513), r19)
				r5 = fma(r2, (-0.0010000000474974513), r20)
				r21 = r22
				r23 = r11
				r1 = r5
			end
			r5 = (0.0 - r21)
			r21 = (r7 + r5)
			r5 = (0.0 - r23)
			r23 = (r19 + r5)
			r5 = (0.0 - r1)
			r1 = (r20 + r5)
			r5 = (r21 * r12)
			r11 = (r21 * r15)
			r22 = fma(r23, r13, r5)
			r5 = (r21 * r8)
			r21 = fma(r23, r16, r11)
			r11 = fma(r1, r14, r22)
			r22 = fma(r23, r9, r5)
			r5 = fma(r1, r17, r21)
			r21 = (0.0 + r11)
			r11 = fma(r1, r10, r22)
			r1 = (0.0 + r5)
			r5 = (r3 + (-0.090000003576278687))
			r22 = (r21 * r21)
			r23 = (0.0 + r11)
			r11 = fma(r1, r1, r22)
			r22 = fma(r23, r23, r11)
			r11 = sqrt(r22)
			r22 = (r11 < 0.0010000000474974513)
			r11 = (r3 >= 0.090000003576278687)
			r2 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r6 = (r3 >= 0)
			r18 = (r6 and 1.0 or 0.0)
			r6 = fma(r11, 9.3333326710595284, 0.6600000262260437)
			r24 = fma(r11, 4.3333330021964311, 1.8999999761581421)
			r11 = fma(r18, (-0.6600000262260437), 0.6600000262260437)
			r25 = (r3 >= 0.17000000178813934)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r18, (-1.8999999761581421), 1.8999999761581421)
			r27 = (0.0 - r2)
			r28 = fma(r18, r27, r18)
			r18 = r21
			r21 = r1
			r1 = r23
			if r22 then
				r22 = (r7 * r8)
				r23 = (r7 * r15)
				r27 = (r7 * r12)
				r29 = fma(r19, r9, r22)
				r22 = fma(r19, r16, r23)
				r23 = fma(r19, r13, r27)
				r27 = fma(r20, r10, r29)
				r29 = fma(r20, r17, r22)
				r22 = fma(r20, r14, r23)
				r23 = (0.0 + r27)
				r27 = (0.0 + r29)
				r29 = (0.0 + r22)
				r18 = r29
				r21 = r27
				r1 = r23
			end
			r23 = (r18 * r18)
			r27 = fma(4.9999998137354815, r5, 1.5)
			r29 = (r3 + (-0.17000000178813934))
			r22 = fma(3.2499999534338704, r5, 2.2899999618530273)
			r5 = fma(r6, r28, r11)
			r11 = (r3 >= 0.2800000011920929)
			r6 = (r11 and 1.0 or 0.0)
			r11 = fma(r21, r21, r23)
			r23 = (0.0 - r26)
			r30 = fma(r2, r23, r2)
			r23 = fma(r24, r28, r25)
			r24 = (r3 + (-0.2800000011920929))
			r25 = fma(3.5454544346194616, r29, 1.8999999761581421)
			r28 = A.ScaleAttr[4]
			r2 = fma(0.9090922144818967, r29, 2.5499999523162842)
			r29 = fma(r1, r1, r11)
			r11 = fma(r27, r30, r5)
			r5 = rsq(r29)
			r29 = (0.0 - r6)
			r27 = fma(r26, r29, r26)
			r29 = fma(r22, r30, r23)
			r30 = fma(1.1111108903531763, r24, 2.2899999618530273)
			r22 = (r3 >= 0.55000001192092896)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(0.44444400292857478, r24, 2.6500000953674316)
			r24 = (r3 + (-0.55000001192092896))
			r26 = fma(r25, r27, r11)
			r25 = fma(r2, r27, r29)
			r29 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r11 = (0.0 - r23)
			r31 = fma(r6, r11, r6)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = A.ScaleAttr[2]
			K[13] = (r5 * r21)
			r21 = fma(0.91111132598218192, r24, 2.5899999141693115)
			K[10] = (r5 * r1)
			r1 = fma(0.51111116703645831, r24, 2.7699999809265137)
			r24 = fma(r22, r31, r25)
			r22 = (0.0 - r3)
			r25 = fma(r23, r22, r23)
			r23 = (0.0 - W[16][3])
			r22 = (K[13] * r23)
			r23 = fma(r30, r31, r26)
			K[7] = (r5 * r18)
			r5 = (0.0 - W[16][1])
			r18 = (K[10] * r5)
			r5 = fma(r1, r25, r24)
			r24 = (0.0 - W[16][2])
			r1 = (0.0 - r22)
			r22 = fma(K[10], r24, r1)
			r24 = fma(r21, r25, r23)
			r23 = (0.0 - W[16][2])
			r21 = (K[7] * r23)
			r23 = (0.0 - W[16][3])
			r25 = (0.0 - r18)
			r18 = fma(K[7], r23, r25)
			r23 = fma(r3, 3, r5)
			r5 = (r22 * r22)
			r25 = fma(r3, 3, r24)
			r3 = fma(r7, r28, r29)
			r29 = A.EmtMat0Attr[4]
			r7 = (0.0 - W[16][1])
			r24 = (0.0 - r21)
			r21 = fma(K[13], r7, r24)
			r24 = fma(r19, r28, r27)
			r27 = (r23 * r6)
			r6 = fma(r18, r18, r5)
			r5 = (r4 * r25)
			r4 = (r3 * r12)
			r12 = A.EmtMat1Attr[4]
			r25 = fma(r20, r28, r2)
			r20 = (r3 * r15)
			r15 = fma(r21, r21, r6)
			K[16] = (r27 * D[3][3])
			r27 = rsq(r15)
			r15 = fma(r24, r13, r4)
			r13 = A.EmtMat2Attr[4]
			K[12] = (r5 * D[3][2])
			r5 = (r3 * r8)
			r8 = fma(r24, r16, r20)
			r20 = fma(r25, r14, r15)
			r15 = fma(r24, r9, r5)
			r24 = fma(r25, r17, r8)
			K[8] = (r22 * r27)
			K[9] = (r20 + r29)
			K[17] = (r18 * r27)
			r18 = fma(r25, r10, r15)
			K[15] = (r21 * r27)
			K[14] = (r24 + r12)
			K[11] = (r18 + r13)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0.89999997615814209, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[16] * r5)
			r5 = (K[12] * r9)
			r9 = (r8 * K[7])
			r7 = (r8 * K[13])
			r6 = (r8 * K[10])
			r8 = fma(r5, K[8], r9)
			r9 = fma(r5, K[17], r7)
			r7 = (r8 + K[9])
			r8 = fma(r5, K[15], r6)
			r5 = (r9 + K[14])
			r9 = (0.0 + r7)
			r7 = (r8 + K[11])
			r8 = (0.0 + r5)
			r5 = (r9 * W[0][1])
			r6 = (r9 * W[1][1])
			r10 = (0.0 + r7)
			r7 = (r9 * W[2][1])
			r11 = fma(r8, W[0][2], r5)
			r5 = fma(r8, W[1][2], r6)
			r6 = fma(r8, W[2][2], r7)
			r7 = (r9 * W[3][1])
			r12 = fma(r10, W[0][3], r11)
			r11 = fma(r10, W[1][3], r5)
			r5 = fma(r10, W[2][3], r6)
			r6 = fma(r8, W[3][2], r7)
			r7 = (r12 + W[0][4])
			r12 = (r11 + W[1][4])
			r11 = (r5 + W[2][4])
			r5 = fma(r10, W[3][3], r6)
			r6 = (r7 * W[7][1])
			r13 = (r7 * W[6][1])
			r7 = (r11 + 0.05000000074505806)
			r11 = (r5 + W[3][4])
			r5 = fma(r12, W[7][2], r6)
			r6 = fma(r12, W[6][2], r13)
			r12 = (r9 * W[11][1])
			r13 = (r9 * W[9][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r7, W[7][3], r5)
			r5 = fma(r7, W[6][3], r6)
			r7 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[9][2], r13)
			r13 = fma(r8, W[8][2], r14)
			r14 = fma(r11, W[7][4], r9)
			r9 = fma(r11, W[6][4], r5)
			r5 = (1.0 / r14)
			r14 = fma(r10, W[11][3], r7)
			r7 = fma(r10, W[9][3], r12)
			r12 = fma(r10, W[8][3], r13)
			r10 = (r14 + W[11][4])
			r14 = (r7 + W[9][4])
			r7 = (r12 + W[8][4])
			r12 = (r9 * r5)
			r5 = (r12 * r10)
			r2 = r7
			r3 = r14
			r1 = r5
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

